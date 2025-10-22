FROM jupyter/base-notebook:python-3.11

# Create separate mount points for notebooks and data and set correct ownership
USER root
RUN mkdir -p /home/jovyan/notebooks /home/jovyan/data \
    && chown -R jovyan:users /home/jovyan/notebooks /home/jovyan/data

USER jovyan

# Copy requirements and install Python packages
# We switch to root briefly to perform system-level installs if needed, then return to jovyan
USER root
COPY --chown=jovyan:users requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt && rm /tmp/requirements.txt
USER jovyan

# Declare volumes so they can be mounted separately by consumers of the image
VOLUME ["/home/jovyan/notebooks", "/home/jovyan/data"]

EXPOSE 8888

# Start the notebook server with the notebook directory set to the notebooks volume.
# For production you should set a token or password via environment variables (JUPYTER_TOKEN / JUPYTER_PASSWORD).
CMD ["start-notebook.sh", "--NotebookApp.notebook_dir=/home/jovyan/notebooks"]